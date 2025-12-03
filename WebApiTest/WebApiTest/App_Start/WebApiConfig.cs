using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Cors;

namespace WebApiTest
{
    public static class WebApiConfig
    {
        public static void Register(HttpConfiguration config)
        {
            // Enable CORS for a specific origin, headers, and methods
            var cors = new EnableCorsAttribute(
                origins: "https://localhost:44338", // Specify the client's origin
                headers: "*",                    // Allow all headers
                methods: "*"                     // Allow all HTTP methods (GET, POST, PUT, DELETE, etc.)
            );
            config.EnableCors(cors);

            // Rutas de API web
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "DefaultApi",
                routeTemplate: "api/{controller}/{id}",
                defaults: new { id = RouteParameter.Optional }
            );
        }
    }
}
